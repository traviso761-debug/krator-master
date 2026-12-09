/* ================================================================= XANADU: modular temples, the hall laid out (PLAN-MODULAR-TEMPLES.md section 5)
   [G data]: plain records and pure functions; no three.js, no DOM, no draws: everything follows from the record's slots.
   XTEMPLE.hall(T) lays out a temple's nave and sanctum: the two rooms' inner faces, the portal between them, the street door,
   the columns, and every piece of furniture and dress by layer, each placed. A drawer (88xc) draws it; a furnishing pass places
   the catalog pieces. The sanctum is layered on the axis (the sanctum's back wall is its -z end, the nave lies +z of it):
     throne   the stepped dais against the back wall (kind 'dais', a step each)
     focus    what stands on it: a catalog piece, or the Order's venerated thing (kind 'venerate': a piece the catalog owes)
              and in a great sanctum of an Order its cult image (kind 'image': {id, s, w, d, h, plinth}, a statue of
              kits/xanadu/extra/77a, behind the venerated thing on a top step 1 m deeper: XTEMPLE.imageOf, IMAGE_D)
     back     the wall behind it (kind 'back': the part), the Wheel over it (kind 'wheel')
     offer    the honey altar and the milk altar before the dais (beside it in a narrow room), the seven bowls, lamp racks, censers
     flank    banners, lamp trees, or the hour drum and the gong
     ceil     the ceiling's part (kind 'ceil'); light: a wheel or rings of lamps (kinds 'lampwheel', 'rings'), two lamps on the throne's step ('altarlamp'), lamps on a great nave's columns ('collamp') or hung down a small one's axis ('hanglamp'), or pieces
     floor    the runner on the axis, a carpet (kinds 'runner', 'carpet'), cushions before the throne
   and the nave: its runner, its seats (kind 'seat': exactly XTEMPLE.seats(T) of them, on XTEMPLE.seatSpots), its walls' dress
   (prayer wheels as pieces; kinds 'hanging', 'muralband'), its light.
   The great tier adds: the throne free of the back wall and eight columns, the inner kora's wheels (layer 'kora'), the gallery over
   the nave's door with the Prismarch's seat (kind 'gallery'), and the Order's showpiece (layer 'show'), counted in hall.show
   {part, count}: lamp tiers and bow racks down the nave's walls (kinds 'lamptier', 'bowrack': count each), the Light Wall and its
   bands of colour ('lightwall', 'lightbands'), walls of scripture boxes ('boxwall'), a rill and a hearth ('rill', 'hearth'), the
   shaft of light ('lightshaft'), basins and ward beds ('basin'; the beds are pieces), cots for seats (pieces, seat: true) and
   the wheels' covers ('wheelcover').
   An item: {layer, kind, room ('sanctum' | 'nave'), x, z, ry, y (above the room's floor: a dais step's foot, a piece on the
   dais), and for kind 'piece' its catalog key (a wall or ceiling piece's height is the catalog's: KratorFurniture.furnAnchorY)}.
   Coordinates are the temple's local frame (88w); a catalog piece faces +z at ry 0, its back on -z.
   The axis is kept clear 1.4 m wide from the street door to the offerings: tests/test-temple.js checks every item against it. */
(function(X){
 'use strict';
 const R=x=>Math.round(x*100)/100,P=X.PARTS,PI=Math.PI;
 function hall(T){const S=T.slots,O=X.orderOf(T),N=X.inner(T,'nave'),A=X.inner(T,'sanctum'),items=[],cols=[];
  const sw=A.x1-A.x0,sd=A.z1-A.z0,nw=N.x1-N.x0,nd=N.z1-N.z0,L=T.style.lavish,shelves=[];
  const LORE=typeof XLORE!=='undefined'?XLORE:(typeof require==='function'?require('./88wab-xt-lore-books.js'):null);
  const put=(layer,kind,room,o)=>{items.push(Object.assign({layer,kind,room},o));};
  const piece=(layer,room,key,x,z,ry,y)=>put(layer,'piece',room,{key,x:R(x),y:R(y==null?0:y),z:R(z),ry:R(ry==null?0:ry)});
  const portal={w:R(Math.min(sw-.8,Math.max(2.2,sw*.72))),h:R(Math.min(N.h,A.h)-.5),z:R((A.z1+N.z0)/2)};
  const door={w:T.wealth==='temple'?2.2:1.6,h:R(Math.min(3,N.h-.6)),z:R(N.z1+N.t/2)};
  /* ---- the sanctum: the dais against the back wall, each step 0.4 m, narrower and shallower than the one below */
  const great=T.wealth==='great',show=S.show||null;
  const I=X.imageOf(T),n=P[S['sh.throne']].tiers,W0=R(Math.min(sw*.6,5.2)),D0=R(X.daisD(sd)+(I?X.IMAGE_D:0)),zb=R(A.z0+X.daisBack(T.wealth,!!I)),zf=R(zb+D0);
  for(let i=0;i<n;i++)put('throne','dais','sanctum',{x:0,y:R(i*.4),z:R(zb+(D0-i*.25)/2),w:R(W0-i*.5),d:R(D0-i*.25),h:.4,step:i});
  const ty=R(n*.4),topD=R(D0-(n-1)*.25),topW=R(W0-(n-1)*.5),room=R(A.h-ty-.3),foc=S['sh.focus'];
  /* the Order's image (kind 'image', a statue of kits/xanadu/extra/77a) seated at the back of the top step, the venerated thing
     before it on its front IMAGE_D + 0.1 m: as large as the shrines' (1.7 times life standing, 2.0 seated) where it fits the
     step and clears the ceiling */
  let fz=R(zb+topD/2);
  /* the image on a pedestal (1.1 m seated, 0.6 m standing) so it rises over what stands before it, which is kept to 1.6 m */
  if(I){const back=R(topD-X.IMAGE_D-.1),ped=I.seated?1.1:.6,sc=R(Math.min(I.seated?2:1.7,(back-.2)/I.d,(topW-.3)/I.w,(room-ped-.2)/I.h));
   put('focus','image','sanctum',{id:I.id,name:I.name,x:0,y:ty,z:R(zb+.1+I.d*sc/2),s:sc,w:R(I.w*sc),d:R(I.d*sc),h:R(I.h*sc),plinth:ped,seated:I.seated});
   fz=R(zb+topD-(X.IMAGE_D+.1)/2);}
  const V=X.venerated(T);
  if(foc==='veneration'&&V&&!V.piece)put('focus','venerate','sanctum',{id:V.id,name:V.name,x:0,y:ty,z:fz,
   w:R(Math.min(topW-.4,2.2)),h:R(Math.min(room,I?1.6:2.6)),owed:true});
  else piece('focus','sanctum',foc==='veneration'&&V?V.piece:P[foc==='veneration'?'damsel':foc].piece,0,fz,0,ty);
  /* the wall behind the throne, and the Wheel over it, whole, under the ceiling (not where the Wheel itself is on the throne) */
  const wr=foc==='wheel'?0:R(Math.max(.35,Math.min(.7,sw*.075))),bw=R(Math.min(sw-.6,W0+1.2)),bh=R(Math.min(A.h-.4-(wr?2*wr+.25:0),Math.max(3,ty+Math.min(room,3.2)+.4)));
  put('back','back','sanctum',{part:S['sh.back'],tile:T.style.tile,x:0,y:0,z:R(A.z0+.03),w:bw,h:bh});
  if(wr)put('back','wheel','sanctum',{x:0,y:R(bh+wr+.14),z:R(A.z0+.1),r:wr});
  /* the offerings: the two altars before the dais either side of the axis, or beside the dais where the room is narrow */
  const off=S['sh.offer'],wide=sw>=5.7&&sd-D0>=3.0;
  if(wide){piece('offer','sanctum','xanadu_court_honey_altar',-1.5,zf+.8,0);piece('offer','sanctum','xanadu_court_milk_altar',1.5,zf+.8,0);}
  else{piece('offer','sanctum','xanadu_court_honey_altar',A.x0+.52,zb+1.15,PI/2);piece('offer','sanctum','xanadu_court_milk_altar',A.x1-.52,zb+1.15,-PI/2);}
  if(off!=='altars'){piece('offer','sanctum','qiblai_common_seven_offering_bowls',0,zb+D0-.32,0,.4);
   if(show!=='library')for(const s of[-1,1])piece('offer','sanctum','xanadu_common_butter_lamp_rack',s*(sw/2-.25),R(Math.min(A.z1-1.2,zf+(wide?2.6:1.5))),-s*PI/2);}
  if(off==='full')for(const s of[-1,1])piece('offer','sanctum','xanadu_court_censer',s*(W0/2+.5),zf+.05,0);
  const fl=S['sh.flank'],gap=(sw-W0)/2;
  if(fl==='orderbanners'){const key=O&&O.banner?O.banner:'qiblai_court_spoke_banner';
   for(const s of[-1,1])put('flank','piece','sanctum',{key,x:R(s*(gap>=1.3?W0/2+gap/2:sw/2-.7)),y:0,z:R(A.z0+.08),ry:0,spoke:O?O.spoke:null});}
  /* lamp trees at the dais's front corners; in the great tier on its first step, clear of the columns that ring the throne */
  else if(fl==='lamptrees')for(const s of[-1,1]){if(great)piece('flank','sanctum','xanadu_court_lamp_tree',s*(W0/2-.55),zf-.55,0,.4);else piece('flank','sanctum','xanadu_court_lamp_tree',s*Math.min(sw/2-.55,W0/2+.6),zf+.05,0);}
  else if(fl==='drumgong'){piece('flank','sanctum','xanadu_common_hour_drum',-(sw/2-.85),A.z1-.95,PI/2);piece('flank','sanctum','xanadu_common_alarm_gong',sw/2-.5,A.z1-1.1,-PI/2);}
  /* the great columns: pairs either side of the axis, behind the altars and short of the room's front corners (where the drum,
     the gong and the lamp trees stand) */
  const cn=P[S['sh.cols']]?P[S['sh.cols']].n:0,cx=R(great?sw*.36:Math.max(1.6,sw*.33));
  /* the great tier: eight, four a side from behind the throne to the room's front; the inner kora runs outside them, along the
     walls, where the prayer wheels stand (not where a wall of scripture boxes does) */
  if(cn===8){const z0=A.z0+1.4,z1=A.z1-2.2;for(let i=0;i<4;i++)for(const s of[-1,1])cols.push({room:'sanctum',x:s*cx,z:R(z0+(z1-z0)*i/3),h:A.h,r:.4});
   if(show!=='library'){const k=Math.max(1,Math.floor((zf-A.z0-.6)/2.3));for(let i=0;i<k;i++)for(const s of[-1,1])piece('kora','sanctum','xanadu_common_prayer_wheels',s*(sw/2-.21),A.z0+.5+(zf-A.z0-.6)*(i+.5)/k,-s*PI/2);}
   const bx=(sw-bw)/2;if(bx>=2.2)for(const s of[-1,1])piece('kora','sanctum','xanadu_common_prayer_wheels',s*(bw/2+bx/2),A.z0+.21,0);}
  else if(cn){const z0=zf+1.75,z1=A.z1-2.2,k=cn/2;
   for(let i=0;i<k;i++)for(const s of[-1,1])cols.push({room:'sanctum',x:s*cx,z:R(k===1||z1<=z0?(z0+z1)/2:z0+(z1-z0)*i/(k-1)),h:A.h,r:.34});}
  for(const c of X.naveCols(T))cols.push({room:'nave',x:c.x,z:c.z,h:N.h,r:c.r});
  put('ceil','ceil','sanctum',{part:S['sh.ceil']});
  /* every throne has its two lamps, on the dais's first step at its front corners (kind 'altarlamp'): whatever else lights the
     room, what is venerated is never in the dark */
  for(const s of[-1,1])put('light','altarlamp','sanctum',{x:R(s*(W0/2-.3)),y:R(P[S['sh.throne']].tiers?.4:0),z:R(zf-.22)});
  const li=S['sh.light'],lz=R((zf+A.z1)/2);
  if(li==='lampwheel')put('light','lampwheel','sanctum',{x:0,y:R(A.h-P.lampwheel.drop),z:lz,r:R(Math.max(.8,Math.min(1.6,sw*.2)))});
  else if(li==='rings')put('light','rings','sanctum',{x:0,y:R(A.h-P.rings.drop),z:lz,r:R(Math.max(1,Math.min(2.2,sw*.24)))});
  else if(li==='chandelier')piece('light','sanctum','xanadu_court_great_chandelier',0,lz,0);
  else if(li==='lamps')for(const s of[-1,1])piece('light','sanctum','xanadu_court_lamp_tree',s*(sw/2-.55),A.z1-.55,0);
  /* daylight alone lights no throne by night: in a great sanctum a lamp tree stands either side of the dais */
  else if(li==='daylight'&&great)for(const s of[-1,1])piece('light','sanctum','xanadu_court_lamp_tree',s*3.3,zf-.6,0);
  const fo=S['sh.floor'];
  if(fo!=='runner')put('floor','carpet','sanctum',{x:0,z:R((zf+A.z1)/2+.15),w:R(sw-1.0),d:R(A.z1-zf-.5)});
  put('floor','runner','sanctum',{x:0,z:R((zf+.3+A.z1)/2),w:1.4,d:R(A.z1-zf-.3)});
  /* cushions before the throne, between the aisle and the columns where there is room for them */
  if(fo==='cushionring'&&A.z1-zf>=4.4&&(!cn||cx>=2.5))for(const s of[-1,1])piece('floor','sanctum','xanadu_court_floor_cushions',s*(cn?R((1.35+cx-1.1)/2):1.9),zf+3.2,PI);
  /* ---- the nave: the runner down the axis, the seats, the walls, the light */
  if(show==='rill'){put('show','rill','nave',{x:0,z:R((N.z0+N.z1)/2),w:.3,d:R(nd)});put('show','rill','sanctum',{x:0,z:R((zf+A.z1)/2),w:.3,d:R(A.z1-zf)});
   put('show','hearth','nave',{x:R(N.x1-.9),z:R(N.z1-3.2),w:1.4,d:1.4});}
  else if(L>=.3)put('floor','runner','nave',{x:0,z:R((N.z0+N.z1)/2),w:1.4,d:R(nd)});
  const spots=X.seatSpots(T).slice(0,X.seats(T));
  for(const s of spots){if(S['nv.seats']==='cots')put('seats','piece','nave',{key:'xanadu_common_dream_cot',x:s.x,y:0,z:s.z,ry:0,seat:true});else put('seats','seat','nave',{part:S['nv.seats'],x:s.x,z:s.z});}
  /* a grand chapel's showpiece (88w slot 'show'), what it holds counted; where it takes the nave's walls, their own dress gives way */
  let count=null;const z0n=N.z0+.8,z1n=N.z1-1.6,wallShow=show==='lampwall'||show==='bowwall'||show==='lightwall'||show==='basins'||show==='library'||show==='horns';
  if(show==='lampwall'||show==='bowwall'){const total=T.style.showN,tiers=show==='lampwall'?4:3;count=0;
   for(const s of[-1,1]){const c=s<0?Math.ceil(total/2):Math.floor(total/2);count+=c;put('show',show==='lampwall'?'lamptier':'bowrack','nave',{face:s,z0:R(z0n),z1:R(z1n),tiers,per:Math.ceil(c/tiers),count:c});}}
  else if(show==='lightwall'){const cols=Math.max(3,Math.floor((z1n-z0n)/1.5)),rows=Math.max(2,Math.floor((N.h-2.2)/1.5));count=rows*cols;
   put('show','lightwall','nave',{face:1,z0:R(z0n),z1:R(z1n),y0:1.2,y1:R(N.h-.9),rows,cols,count});put('show','lightbands','nave',{z0:R(z0n+1),z1:R(z1n-1),n:7,x1:R(N.x1-.3)});}
  else if(show==='basins'){count=T.style.showN;for(let i=0;i<count;i++)put('show','basin','nave',{x:R(-(N.x1-2.5)),z:R(z0n+(z1n-z0n)*(i+.5)/count),r:.32});
   const kb=Math.max(1,Math.floor((z1n-z0n)/2.7));for(let i=0;i<kb;i++)for(const s of[-1,1])if(s>0||i%2)put('show','piece','nave',{key:'qiblai_court_hospital_chirurgy_bed',x:R(s*(N.x1-.5)),y:0,z:R(z0n+(z1n-z0n)*(i+.5)/kb),ry:R(-s*PI/2)});}
  else if(show==='library'){   /* shelves of scripture boxes down both walls of the sanctum and of the nave, floor to ceiling, every box counted.
      A shelf is a bay of them about 2.2 m long with a reading stand before it, and carries one book of lore (88wab, XLORE): the
      owner, 2026-12-07, "players will be able to read a book of lore at each shelf". Shelf ids are stable: <hall>/shelf/<room>.<E|W>.<n> */
   /* style.stacks 2 (the great tier): a gallery round the nave at the door gallery's height, a walk 1.3 m wide on brackets down each
      wall ('stackwalk') reached by a flight at the sanctum's end ('stackstair'), a second level of shelves along it. An upper shelf
      is read standing at it (read.y its floor); it has a lamp of its own (88wd) and no stand */
   const gal=great&&T.style.stacks>=2,gyl=gal?R(Math.max(3.4,N.h*.5)):0,run=gal?R(gyl/Math.tan(.61)):0;
   count=0;for(const rm of[['sanctum',A,A.z0+.6,A.z1-.6],['nave',N,z0n+(gal?run+.3:0),z1n]]){const bays=Math.max(1,Math.round((rm[3]-rm[2])/2.2)),bl=(rm[3]-rm[2])/bays;
    const cols=Math.max(2,Math.floor((bl-.12)/.55)),rows=gal&&rm[0]==='nave'?Math.max(3,Math.floor((gyl-1.2)/.42)):Math.max(3,Math.floor((rm[1].h-1.4)/.42));
    if(gal&&rm[0]==='nave'){const w0=z0n+run,w1=N.z1-3.2,ub=Math.max(1,Math.round((w1-w0)/2.2)),ul=(w1-w0)/ub,uc=Math.max(2,Math.floor((ul-.12)/.55)),ur=Math.max(2,Math.floor((N.h-gyl-1.5)/.42));
     for(const s of[-1,1]){put('show','stackstair','nave',{face:s,z0:R(z0n),z1:R(w0),y1:gyl,w:1.1});put('show','stackwalk','nave',{face:s,z0:R(w0),z1:R(w1),y:gyl,w:1.3});
      for(let b=0;b<ub;b++){const n=shelves.length,bk=LORE?LORE.at(n):null,z0=w0+ul*b,x=s*(N.x1-.2);
       const sh={id:T.id+'/shelf/nave.'+(s>0?'E':'W')+'.g'+b,room:'nave',face:s,level:1,y:gyl,z0:R(z0+.06),z1:R(z0+ul-.06),rows:ur,cols:uc,count:ur*uc,book:bk?bk.id:null,title:bk?bk.title:null,ref:bk?bk.ref:null,
        read:{x:R(x-s*.75),z:R(z0+ul/2),y:gyl}};shelves.push(sh);put('show','boxwall','nave',sh);count+=ur*uc;}}}
    for(const s of[-1,1])for(let b=0;b<bays;b++){const n=shelves.length,bk=LORE?LORE.at(n):null,z0=rm[2]+bl*b,x=s*(rm[1].x1-.2);
     const sh={id:T.id+'/shelf/'+rm[0]+'.'+(s>0?'E':'W')+'.'+b,room:rm[0],face:s,z0:R(z0+.06),z1:R(z0+bl-.06),rows,cols,count:rows*cols,book:bk?bk.id:null,title:bk?bk.title:null,ref:bk?bk.ref:null,
      read:{x:R(x-s*1.0),z:R(z0+bl/2)}};
     shelves.push(sh);put('show','boxwall',rm[0],sh);put('show','readstand',rm[0],{x:R(x-s*.62),z:R(z0+bl/2),ry:R(-s*PI/2),shelf:sh.id});count+=rows*cols;}}}
  else if(show==='lightshaft'){count=1;put('show','lightshaft','sanctum',{x:0,z:fz,r:.9,y:R(A.h)});}
  /* the watch on the Singing Gjár: eight listening horns through the east wall, one a fissure, and a watch desk before each */
  else if(show==='horns'){count=8;for(let i=0;i<count;i++){const z=R(z0n+(z1n-z0n)*(i+.5)/count);put('show','horn','nave',{face:1,x:R(N.x1-.45),y:1.5,z,n:i});
    put('show','readstand','nave',{x:R(N.x1-1.2),z,ry:R(-PI/2),watch:i});}}
  else if(show==='cotshall')count=spots.length;
  else if(show==='rill')count=1;
  /* the gallery over the nave's door, the Prismarch's seat on it, facing the throne */
  if(great){const gy=R(Math.max(3.4,N.h*.5)),gd=3.2;put('gallery','gallery','nave',{z:R(N.z1-gd/2),d:gd,y:gy,w:R(nw)});
   /* the Prismarch's seat is Qiblai's: an Order's house elsewhere keeps the gallery without it */
   if(T.style.site==='qiblai')put('gallery','piece','nave',{key:'qiblai_court_prismarch_seat',x:0,y:gy,z:R(N.z1-1.3),ry:R(PI),spoke:O?O.spoke:null});}
  const wl=wallShow?null:S['nv.walls'];
  if(wl==='wheels'&&show==='cotshall'){const k=Math.max(1,Math.floor((nd-1.4)/2.4));for(let i=0;i<k;i++)for(const s of[-1,1]){const z=N.z0+.7+(nd-1.4)*(i+.5)/k;
    piece('walls','nave','xanadu_common_prayer_wheels',s*(nw/2-.21),z,-s*PI/2);put('show','wheelcover','nave',{face:s,z:R(z),w:1.9,h:1.35});}}
  else if(wl==='wheels'){const k=Math.max(1,Math.floor((nd-1.4)/2.4));for(let i=0;i<k;i++)for(const s of[-1,1])piece('walls','nave','xanadu_common_prayer_wheels',s*(nw/2-.21),N.z0+.7+(nd-1.4)*(i+.5)/k,-s*PI/2);}
  else if(wl==='hangings'){const k=Math.max(1,Math.floor((nd-1)/3.2));for(let i=0;i<k;i++)for(const s of[-1,1])put('walls','hanging','nave',{face:s,z:R(N.z0+.5+(nd-1)*(i+.5)/k),w:1.3,y:R(N.h*.22),h:R(N.h*.5)});}
  else if(wl==='muralband')for(const s of[-1,1])put('walls','muralband','nave',{face:s,tile:T.style.tile,z:R((N.z0+N.z1)/2),w:R(nd-.6),y:R(Math.min(1.2,N.h*.3)),h:.9});
  put('ceil','ceil','nave',{part:'beams'});
  const nl=S['nv.light'],nz=R((N.z0+N.z1)/2);
  if(nl==='lampwheel')put('light','lampwheel','nave',{x:0,y:R(N.h-P.lampwheel.drop),z:nz,r:R(Math.max(.8,Math.min(1.6,nw*.16)))});
  else if(nl==='rings')put('light','rings','nave',{x:0,y:R(N.h-P.rings.drop),z:nz,r:R(Math.max(1,Math.min(2.2,nw*.2)))});
  else{for(const s of[-1,1])piece('light','nave','xanadu_court_lamp_tree',s*(nw/2-.6),N.z0+.6,0);
   /* two lamp trees at the sanctum's end leave the far seats dark: lamps hung from the beams down the axis (kind 'hanglamp') */
   if(!great){const k=Math.max(1,Math.round(nd/3.6)),nc=cols.filter(c=>c.room==='nave');let hx=nw>12?nw/4:0;   /* a wide nave: a row either side */
    if(hx&&nc.some(c=>Math.abs(Math.abs(c.x)-hx)<.7))hx-=.9;
    for(let i=0;i<k;i++)for(const s of hx?[-1,1]:[1])put('light','hanglamp','nave',{x:R(s*hx),y:R(Math.max(2.5,N.h-1)),z:R(N.z0+nd*(i+.5)/k)});}}
  /* a great nave is too wide for what hangs on its axis: a lamp on a bracket on every column, on its aisle side ('collamp') */
  if(great)for(const c of cols)if(c.room==='nave')put('light','collamp','nave',{x:R(c.x-Math.sign(c.x)*(c.r+.16)),y:2.6,z:c.z});
  return{id:T.id,order:O?O.key:null,floorY:R(T.frame.plinth+N.y),nave:N,sanctum:A,portal,door,cols,items,seats:spots.length,show:show?{part:show,count}:null,shelves};}
 X.HALL_FLOOR=.3;   /* a hall drawn on its own stands on a podium this high (88xc): its floor, in the drawn hall's frame */
 X.hall=hall;
})(typeof XTEMPLE!=='undefined'?XTEMPLE:require('./88w-xt-temple-record.js'));
if(typeof module!=='undefined')module.exports=typeof XTEMPLE!=='undefined'?XTEMPLE:require('./88w-xt-temple-record.js');
