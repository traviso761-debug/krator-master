/* ================================================================= XANADU: modular temples, the hall laid out (PLAN-MODULAR-TEMPLES.md section 5)
   [G data]: plain records and pure functions; no three.js, no DOM, no draws: everything follows from the record's slots.
   XTEMPLE.hall(T) lays out a temple's nave and sanctum: the two rooms' inner faces, the portal between them, the street door,
   the columns, and every piece of furniture and dress by layer, each placed. A drawer (88xc) draws it; a furnishing pass places
   the catalog pieces. The sanctum is layered on the axis (the sanctum's back wall is its -z end, the nave lies +z of it):
     throne   the stepped dais against the back wall (kind 'dais', a step each)
     focus    what stands on it: a catalog piece, or the Order's venerated thing (kind 'venerate': a piece the catalog owes)
     back     the wall behind it (kind 'back': the part), the Wheel over it (kind 'wheel')
     offer    the honey altar and the milk altar before the dais (beside it in a narrow room), the seven bowls, lamp racks, censers
     flank    banners, lamp trees, or the hour drum and the gong
     ceil     the ceiling's part (kind 'ceil'); light: a wheel or rings of lamps (kinds 'lampwheel', 'rings'), or pieces
     floor    the runner on the axis, a carpet (kinds 'runner', 'carpet'), cushions before the throne
   and the nave: its runner, its seats (kind 'seat': exactly XTEMPLE.seats(T) of them, on XTEMPLE.seatSpots), its walls' dress
   (prayer wheels as pieces; kinds 'hanging', 'muralband'), its light.
   An item: {layer, kind, room ('sanctum' | 'nave'), x, z, ry, y (above the room's floor: a dais step's foot, a piece on the
   dais), and for kind 'piece' its catalog key (a wall or ceiling piece's height is the catalog's: KratorFurniture.furnAnchorY)}.
   Coordinates are the temple's local frame (88w); a catalog piece faces +z at ry 0, its back on -z.
   The axis is kept clear 1.4 m wide from the street door to the offerings: tests/test-temple.js checks every item against it. */
(function(X){
 'use strict';
 const R=x=>Math.round(x*100)/100,P=X.PARTS,PI=Math.PI;
 function hall(T){const S=T.slots,O=X.orderOf(T),N=X.inner(T,'nave'),A=X.inner(T,'sanctum'),items=[],cols=[];
  const sw=A.x1-A.x0,sd=A.z1-A.z0,nw=N.x1-N.x0,nd=N.z1-N.z0,L=T.style.lavish;
  const put=(layer,kind,room,o)=>{items.push(Object.assign({layer,kind,room},o));};
  const piece=(layer,room,key,x,z,ry,y)=>put(layer,'piece',room,{key,x:R(x),y:R(y==null?0:y),z:R(z),ry:R(ry==null?0:ry)});
  const portal={w:R(Math.min(sw-.8,Math.max(2.2,sw*.72))),h:R(Math.min(N.h,A.h)-.5),z:R((A.z1+N.z0)/2)};
  const door={w:T.wealth==='temple'?2.2:1.6,h:R(Math.min(3,N.h-.6)),z:R(N.z1+N.t/2)};
  /* ---- the sanctum: the dais against the back wall, each step 0.4 m, narrower and shallower than the one below */
  const n=P[S['sh.throne']].tiers,W0=R(Math.min(sw*.6,5.2)),D0=X.daisD(sd),zb=A.z0+.3,zf=R(zb+D0);
  for(let i=0;i<n;i++)put('throne','dais','sanctum',{x:0,y:R(i*.4),z:R(zb+(D0-i*.25)/2),w:R(W0-i*.5),d:R(D0-i*.25),h:.4,step:i});
  const ty=R(n*.4),fz=R(zb+(D0-(n-1)*.25)/2),room=R(A.h-ty-.3),foc=S['sh.focus'];
  if(foc==='veneration'&&O&&!O.venerate.piece)put('focus','venerate','sanctum',{id:O.venerate.id,name:O.venerate.name,x:0,y:ty,z:fz,
   w:R(Math.min(W0-(n-1)*.5-.4,2.2)),h:R(Math.min(room,2.6)),owed:true});
  else piece('focus','sanctum',foc==='veneration'&&O?O.venerate.piece:P[foc==='veneration'?'damsel':foc].piece,0,fz,0,ty);
  /* the wall behind the throne, and the Wheel over it, whole, under the ceiling (not where the Wheel itself is on the throne) */
  const wr=foc==='wheel'?0:R(Math.max(.35,Math.min(.7,sw*.075))),bw=R(Math.min(sw-.6,W0+1.2)),bh=R(Math.min(A.h-.4-(wr?2*wr+.25:0),Math.max(3,ty+Math.min(room,3.2)+.4)));
  put('back','back','sanctum',{part:S['sh.back'],tile:T.style.tile,x:0,y:0,z:R(A.z0+.03),w:bw,h:bh});
  if(wr)put('back','wheel','sanctum',{x:0,y:R(bh+wr+.14),z:R(A.z0+.1),r:wr});
  /* the offerings: the two altars before the dais either side of the axis, or beside the dais where the room is narrow */
  const off=S['sh.offer'],wide=sw>=5.7&&sd-D0>=3.0;
  if(wide){piece('offer','sanctum','xanadu_court_honey_altar',-1.5,zf+.8,0);piece('offer','sanctum','xanadu_court_milk_altar',1.5,zf+.8,0);}
  else{piece('offer','sanctum','xanadu_court_honey_altar',A.x0+.52,zb+1.15,PI/2);piece('offer','sanctum','xanadu_court_milk_altar',A.x1-.52,zb+1.15,-PI/2);}
  if(off!=='altars'){piece('offer','sanctum','qiblai_common_seven_offering_bowls',0,zb+D0-.32,0,.4);
   for(const s of[-1,1])piece('offer','sanctum','xanadu_common_butter_lamp_rack',s*(sw/2-.25),R(Math.min(A.z1-1.2,zf+(wide?2.6:1.5))),-s*PI/2);}
  if(off==='full')for(const s of[-1,1])piece('offer','sanctum','xanadu_court_censer',s*(W0/2+.5),zf+.05,0);
  const fl=S['sh.flank'],gap=(sw-W0)/2;
  if(fl==='orderbanners'){const key=O&&O.banner?O.banner:'qiblai_court_spoke_banner';
   for(const s of[-1,1])put('flank','piece','sanctum',{key,x:R(s*(gap>=1.3?W0/2+gap/2:sw/2-.7)),y:0,z:R(A.z0+.08),ry:0,spoke:O?O.spoke:null});}
  else if(fl==='lamptrees')for(const s of[-1,1])piece('flank','sanctum','xanadu_court_lamp_tree',s*Math.min(sw/2-.55,W0/2+.6),zf+.05,0);
  else if(fl==='drumgong'){piece('flank','sanctum','xanadu_common_hour_drum',-(sw/2-.85),A.z1-.95,PI/2);piece('flank','sanctum','xanadu_common_alarm_gong',sw/2-.5,A.z1-1.1,-PI/2);}
  /* the great columns: pairs either side of the axis, behind the altars and short of the room's front corners (where the drum,
     the gong and the lamp trees stand) */
  const cn=P[S['sh.cols']]?P[S['sh.cols']].n:0,cx=R(Math.max(1.6,sw*.33));
  if(cn){const z0=zf+1.75,z1=A.z1-2.2,k=cn/2;
   for(let i=0;i<k;i++)for(const s of[-1,1])cols.push({room:'sanctum',x:s*cx,z:R(k===1||z1<=z0?(z0+z1)/2:z0+(z1-z0)*i/(k-1)),h:A.h,r:.34});}
  for(const c of X.naveCols(T))cols.push({room:'nave',x:c.x,z:c.z,h:N.h,r:c.r});
  put('ceil','ceil','sanctum',{part:S['sh.ceil']});
  const li=S['sh.light'],lz=R((zf+A.z1)/2);
  if(li==='lampwheel')put('light','lampwheel','sanctum',{x:0,y:R(A.h-P.lampwheel.drop),z:lz,r:R(Math.max(.8,Math.min(1.6,sw*.2)))});
  else if(li==='rings')put('light','rings','sanctum',{x:0,y:R(A.h-P.rings.drop),z:lz,r:R(Math.max(1,Math.min(2.2,sw*.24)))});
  else if(li==='chandelier')piece('light','sanctum','xanadu_court_great_chandelier',0,lz,0);
  else if(li==='lamps')for(const s of[-1,1])piece('light','sanctum','xanadu_court_lamp_tree',s*(sw/2-.55),A.z1-.55,0);
  const fo=S['sh.floor'];
  if(fo!=='runner')put('floor','carpet','sanctum',{x:0,z:R((zf+A.z1)/2+.15),w:R(sw-1.0),d:R(A.z1-zf-.5)});
  put('floor','runner','sanctum',{x:0,z:R((zf+.3+A.z1)/2),w:1.4,d:R(A.z1-zf-.3)});
  /* cushions before the throne, between the aisle and the columns where there is room for them */
  if(fo==='cushionring'&&A.z1-zf>=4.4&&(!cn||cx>=2.5))for(const s of[-1,1])piece('floor','sanctum','xanadu_court_floor_cushions',s*(cn?R((1.35+cx-1.1)/2):1.9),zf+3.2,PI);
  /* ---- the nave: the runner down the axis, the seats, the walls, the light */
  if(L>=.3)put('floor','runner','nave',{x:0,z:R((N.z0+N.z1)/2),w:1.4,d:R(nd)});
  const spots=X.seatSpots(T).slice(0,X.seats(T));
  for(const s of spots)put('seats','seat','nave',{part:S['nv.seats'],x:s.x,z:s.z});
  const wl=S['nv.walls'];
  if(wl==='wheels'){const k=Math.max(1,Math.floor((nd-1.4)/2.4));for(let i=0;i<k;i++)for(const s of[-1,1])piece('walls','nave','xanadu_common_prayer_wheels',s*(nw/2-.21),N.z0+.7+(nd-1.4)*(i+.5)/k,-s*PI/2);}
  else if(wl==='hangings'){const k=Math.max(1,Math.floor((nd-1)/3.2));for(let i=0;i<k;i++)for(const s of[-1,1])put('walls','hanging','nave',{face:s,z:R(N.z0+.5+(nd-1)*(i+.5)/k),w:1.3,y:R(N.h*.22),h:R(N.h*.5)});}
  else if(wl==='muralband')for(const s of[-1,1])put('walls','muralband','nave',{face:s,tile:T.style.tile,z:R((N.z0+N.z1)/2),w:R(nd-.6),y:R(Math.min(1.2,N.h*.3)),h:.9});
  put('ceil','ceil','nave',{part:'beams'});
  const nl=S['nv.light'],nz=R((N.z0+N.z1)/2);
  if(nl==='lampwheel')put('light','lampwheel','nave',{x:0,y:R(N.h-P.lampwheel.drop),z:nz,r:R(Math.max(.8,Math.min(1.6,nw*.16)))});
  else if(nl==='rings')put('light','rings','nave',{x:0,y:R(N.h-P.rings.drop),z:nz,r:R(Math.max(1,Math.min(2.2,nw*.2)))});
  else for(const s of[-1,1])piece('light','nave','xanadu_court_lamp_tree',s*(nw/2-.6),N.z0+.6,0);
  return{id:T.id,order:O?O.key:null,floorY:R(T.frame.plinth+N.y),nave:N,sanctum:A,portal,door,cols,items,seats:spots.length};}
 X.hall=hall;
})(typeof XTEMPLE!=='undefined'?XTEMPLE:require('./88w-xt-temple-record.js'));
if(typeof module!=='undefined')module.exports=typeof XTEMPLE!=='undefined'?XTEMPLE:require('./88w-xt-temple-record.js');
