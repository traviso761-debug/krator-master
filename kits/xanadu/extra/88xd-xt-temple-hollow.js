/* ================================================================= MODULAR TEMPLES: hollow walls, an OPT-IN (PLAN-MODULAR-TEMPLES.md T3, second half)
   [draw]. Travis, 2026-12-14: "go ahead and build the hollowing code as an opt-in". The temples' masses (88xb xtMass) are solid
   blocks, and their halls are drawn on their own (88xc xtHall, targets/temples). This fragment draws a temple's masses as the
   Vernacular's hollow bodies (kits/iziz-vernacular 69e vnBody, read in place) round rooms the interiors kit plans and the catalog
   furnishes, the street door opening onto the hall. It is opt-in twice over: a page takes it only by listing it (today the
   Black Ninth's page alone, build.py --bandits; 88w, 88xb and 88xc are not touched, so the temples, halls, sheet, Longsong and
   Xanadu Lake pages draw what they always drew), and a builder asks for it per record by calling xtDrawHollow(T, o) where it
   called xtDraw(T). Without an open hollow list (VERN.interiors off, a scaled placement) or the interiors kit, xtDrawHollow is
   xtDraw.
   Plans: 'tower' so far (the shaft, the nave, the gate hall). The other plans fall through to xtDraw until T3 takes them on.
     the shaft ('sanctum' mass)  one body a stage (each leans in by its own batter: vnBody k = 1 - the stage's k), a planned
                                 storey a stage; every pair of storeys shares one wall line (west, back, east in turn: the lower
                                 storey's outline pulled in to the upper one's head on that side), so the planner can run a stair
                                 or a ladder up it (kits/interiors API.md, "The planner's door and stair rules"); the black string
                                 course between stages drawn as a ring in the wall, not a slab across the rooms; arrow slits on the
                                 west and back faces (real glazed openings); its door onto the nave
     the nave                    one body from the shaft's face to its front, its back wall taken out where the shaft's front wall
                                 stands behind it (the corners beside the shaft filled solid, as the solid nave ran them into the
                                 shaft); two rows of timber columns (fixtures to the furnisher); one explicit room, notched round
                                 any solid mass the layout ran into it (a side room, the stair house)
     the gate hall ('porch')     one body, its back wall taken out (the nave's front wall stands there), one explicit room
   o: {item (the wall's box key, else by the skin: XT_HOLLOW.ITEM), floor (key), floorC, t (shaft wall, .8), tn (nave and gate
       hall wall, .6), programs ([[kinds] a storey of the shaft]), nave ('gallery': a floor kept open, benches along it), porch ('shrine'), cutKey (KDOORCUT's key),
       set, culture, wealth, name}
   The item is XT_HOLLOW.item(T, Q, o) (pure: the layout's numbers in, the record out), kept on the group as
   G.userData.xthollow. Doors are counted in KDOORCUT[o.cutKey] (API.md section 7). */
const XT_HOLLOW={cur:null,ITEM:{xbBat:'xbBasB',xBatR:'xWashB',xBatM:'xWashB'},
 /* a storey's rooms: three or four, each kind a room the furnishing floor (tools/asbuilt/furnish_targets.json) holds at any size
    the planner gives it here (a near-square storey's cuts move with the placement: the plain kinds take the big rooms), checked
    over every tower's measures and ten placements */
 PROGRAMS:{tower:[['shrine','store','store','magazine'],['armoury','magazine','store','store'],['dormitory','dormitory','store','store'],
  ['dormitory','dormitory','dormitory','store'],['store','library','dormitory','study'],['dormitory','dormitory','store'],['war_room','store','store'],
  ['dormitory','store','dormitory','store'],['audience','bedroom','store']]}};
(function(){
 const R3=v=>Math.round(v*1000)/1000,SLAB=.25,SIDES=['w','b','e'];
 /* the shaft's storeys in the temple's frame: [{y, h, w, d, k, wt, dt}] from the layout's stages */
 function shaftStoreys(A){return A.ds.map(s=>({y:R3(A.y+s.y0),h:s.h,w:R3(s.w),d:R3(s.d),k:s.k,wt:R3(s.w*s.k),dt:R3(s.d*s.k)}));}
 /* storey i's outline about the shaft's centre: its head, the side it shares with storey i+1 pulled in to that storey's head */
 function shaftPoly(ST,i){const st=ST[i],nx=ST[i+1];let x0=-st.wt/2,x1=st.wt/2,z0=-st.dt/2;const z1=st.dt/2;
  if(nx){const s=SIDES[i%3];if(s==='w')x0=-nx.wt/2;else if(s==='e')x1=nx.wt/2;else z0=-nx.dt/2;}
  return[[x0,z0],[x1,z0],[x1,z1],[x0,z1]].map(p=>p.map(R3));}
 /* a temple's hollow item from its layout: pure */
 function item(T,Q,o){o=o||{};const F=T.frame,P=F.plinth,S=Q.find(A=>A.id==='sanctum'),N=Q.find(A=>A.id==='nave'),Pc=Q.find(A=>A.id==='porch');
  const t=o.t==null?.8:o.t,tn=o.tn==null?.6:o.tn,ST=shaftStoreys(S),off=p=>[R3(p[0]+S.cx),R3(p[1]+S.cz)];
  const progs=o.programs||XT_HOLLOW.PROGRAMS.tower,prog=ST.map((q,i)=>progs[Math.min(i,progs.length-1)]);
  const body={id:'shaft',poly:shaftPoly(ST,0).map(off),y:ST[0].y,levels:ST.map((st,i)=>({h:R3(i===ST.length-1?st.h-.05:st.h-SLAB),poly:shaftPoly(ST,i).map(off)})),
   wall:t,slab:SLAB,roof:'flat',doors:[{at:[R3(S.cx),R3(S.cz+ST[0].dt/2)],w:2.2,to:'street'}],program:prog};
  const rooms=[],G=geom(T,Q,o);
  /* the nave: its head inside the walls, its back on the shaft's face where the wall is out, notched round what stands in it */
  {const g=G.nave,hw=g.w/2*(1-g.k)-tn,zf=R3(g.z1-g.d/2*g.k-tn),zb=R3(g.z0+.02);
   const block=[];for(const A of Q){if(A===S||A===N||A===Pc)continue;const x0=A.cx-A.w/2,x1=A.cx+A.w/2,z0=A.cz-A.d/2,z1=A.cz+A.d/2;
    if(x1>N.cx-hw&&x0<N.cx+hw&&z1>zb&&z0<zb+.05)block.push([x0-.02,x1+.02,z1+.02]);}
   for(const s of[-1,1])block.push(s<0?[-1e3,N.cx-G.shaftHalf,g.z0+tn+.02]:[N.cx+G.shaftHalf,1e3,g.z0+tn+.02]);
   const xs=[N.cx-hw,N.cx+hw];for(const b of block)for(const x of[b[0],b[1]])if(x>N.cx-hw&&x<N.cx+hw)xs.push(x);xs.sort((a,b)=>a-b);
   const back=x=>{let z=zb;for(const b of block)if(x>b[0]&&x<b[1])z=Math.max(z,b[2]);return z;},poly=[];
   for(let i=0;i+1<xs.length;i++){if(xs[i+1]-xs[i]<.01)continue;const z=R3(back((xs[i]+xs[i+1])/2));poly.push([R3(xs[i]),z],[R3(xs[i+1]),z]);}
   const pl=[];for(const p of poly)if(!pl.length||Math.abs(pl[pl.length-1][0]-p[0])>1e-6||Math.abs(pl[pl.length-1][1]-p[1])>1e-6)pl.push(p);
   pl.push([R3(N.cx+hw),zf],[R3(N.cx-hw),zf]);
   const doors=[{at:[R3(N.cx),zb],w:2.2,to:'street',id:'nave.back'}];doors.push({at:[R3(N.cx),zf],w:Pc?2.6:1.6,to:'street',id:'nave.front'});
   rooms.push({id:'nave',kind:o.nave||'gallery',level:0,poly:pl,y:R3(P+.02),h:R3(g.h-.07),doors,
    fixtures:G.cols.map((c,i)=>({id:'col'+i,kind:'post',x:c[0],z:c[1],w:.76,d:.76,reach:false}))});}
  if(Pc){const g=G.porch,hw=g.w/2*(1-g.k)-tn,zf=R3(g.z1-g.d/2*g.k-tn),zb=R3(g.z0+.02);
   rooms.push({id:'gate',kind:o.porch||'shrine',level:0,poly:[[R3(Pc.cx-hw),zb],[R3(Pc.cx+hw),zb],[R3(Pc.cx+hw),zf],[R3(Pc.cx-hw),zf]],y:R3(P+.02),h:R3(g.h-.07),
    doors:[{at:[R3(Pc.cx),zf],w:G.frontW,to:'street',id:'gate.front'},{at:[R3(Pc.cx),zb],w:2.6,to:'street',id:'gate.back'}]});}
  /* the key names the geometry as well as the record (69e plans an item once per key, and a world can give the same id other
     measures: the Hold's tower and the sheet's) */
  const sig=[S.w,S.top,N.w,N.m.d,Pc?Pc.m.d:0].map(v=>Math.round(v*100)).join('x');
  return{key:'xt_hollow_'+T.id+'@'+sig,name:(o.name||'a modular temple')+' (hollow)',set:o.set||'xtemple',culture:o.culture||'xanadu',wealth:o.wealth==null?.6:o.wealth,
   types:['religious'].concat(o.types||[]),residence:false,lot:[T.lot.w,T.lot.d],bodies:[body],rooms,temple:T.id};}
 /* the hollow bodies' numbers: each mass from its own back face (the layout runs a lower mass into a taller one's batter; hollow,
    the walls meet at the faces instead), the nave's columns, the front door's width */
 function geom(T,Q,o){const S=Q.find(A=>A.id==='sanctum'),N=Q.find(A=>A.id==='nave'),Pc=Q.find(A=>A.id==='porch');
  const of=A=>{if(!A)return null;const z0=A.m.cz-A.m.d/2,z1=A.cz+A.d/2,s=A.ds[0];return{cx:A.cx,w:A.w,z0,z1,d:z1-z0,cz:(z0+z1)/2,y:A.y,h:A.m.h,k:1-s.k};};
  const nave=of(N),porch=of(Pc),cols=[];
  {const hw=nave.w/2*(1-nave.k),n=Math.max(2,Math.round((nave.d-6)/5)),dz=(nave.d-6)/(n-1);for(const s of[-1,1])for(let i=0;i<n;i++)cols.push([R3(N.cx+s*hw*.45),R3(nave.z0+3+dz*i)]);}
  const fp=XTEMPLE.PARTS[T.slots.front],frontW=T.slots.front==='portico'?(T.wealth==='temple'?2.2:1.6):fp&&fp.doorW?fp.doorW:1.6;
  return{nave,porch,cols,shaftHalf:S.ds[0].w/2,frontW};}
 XT_HOLLOW.item=item;XT_HOLLOW.geom=geom;XT_HOLLOW.shaftPoly=shaftPoly;XT_HOLLOW.shaftStoreys=shaftStoreys;
})();
/* a ring of four boxes round an open middle, about (cx, cz): outer w x d, inner iw x id */
function xtRing(item,cx,y,cz,h,w,d,iw,id,c){if(w-iw<.02||d-id<.02)return;const tx=(w-iw)/2,tz=(d-id)/2;
 for(const s of[-1,1]){vB(item,cx,y,cz+s*(d/2-tz/2),w,h,tz,0,c);vB(item,cx+s*(w/2-tx/2),y,cz,tx,h,id,0,c);}}
/* the slab round an upper storey's planned floor, from the wall's inner face at the storey's foot (w x d) in to the floor the
   planner lays (the storey's outline inset by the wall, as 69e vnIxStructure clips it) */
function xtFloorRing(cx,cz,y,h,w,d,P,t,item,c){const xs=P.map(p=>p[0]),zs=P.map(p=>p[1]),i=t-.02,ix0=Math.min(...xs)+i,ix1=Math.max(...xs)-i,iz0=Math.min(...zs)+i,iz1=Math.max(...zs)-i;
 const box=(x0,x1,z0,z1)=>{if(x1-x0>.02&&z1-z0>.02)vB(item,(x0+x1)/2,y,(z0+z1)/2,x1-x0,h,z1-z0,0,c);};
 const X0=cx-w/2,X1=cx+w/2,Z0=cz-d/2,Z1=cz+d/2;box(X0,X1,iz1,Z1);box(X0,X1,Z0,iz0);box(X0,ix0,iz0,iz1);box(ix1,X1,iz0,iz1);}
/* the plan the walls are drawn round, planned where the placement stands and brought back into its frame. 69e plans an item once
   at the origin, and the furnisher (and the as-built read) plans it again where it stands; the planner's picks are not the same
   under every translation (a near tie between two cuts flips with the float noise of the world's coordinates: the Hold's tower
   found its eighth storey's doors 0.4 m and a stair's run away from the drawn partitions), so the drawn plan is the placed one */
function xtLocalPlan(item,C){const IX=KratorInteriors,ox=C.x,oz=C.z,ry=C.ry||0,by=C.o.y||0,c=Math.cos(ry),s=Math.sin(ry);
 const inst=IX.sets.instantiate(item,ox,oz,ry,{baseY:by,register:false,seed:0,prefix:'local.'});
 const L=p=>{const dx=p[0]-ox,dz=p[1]-oz;return[dx*c-dz*s,dx*s+dz*c];},Ld=d=>[d[0]*c-d[1]*s,d[0]*s+d[1]*c];
 return{buildings:inst.buildings.map(Bd=>({body:Bd.body,levels:Bd.levels.map(q=>({y:q.y-by,h:q.h})),
   floors:Bd.floors.map(F=>Object.assign({},F,{y:F.y-by,poly:F.poly.map(L),holes:(F.holes||[]).map(H=>H.map(L))})),
   walls:Bd.walls.map(W=>Object.assign({},W,{y:W.y-by,a:L(W.a),b:L(W.b)})),
   stairs:Bd.stairs.map(S=>Object.assign({},S,{y0:S.y0-by,y1:S.y1-by,foot:S.foot&&L(S.foot),top:S.top&&L(S.top),dir:S.dir&&Ld(S.dir),ry:(S.ry||0)-ry}))})),
  rooms:inst.rooms.filter(R=>R.explicit).map(R=>({explicit:true,y:R.y-by,h:R.h}))};}
/* the opt-in's entry: xtDraw with the tower's masses hollow; the hollow list flushed, the storeys planned and the doors counted
   before it returns (the def wrapper of 69e then finds the list empty) */
function xtDrawHollow(T,o){o=o||{};const C=VERN.cur;
 if(!C||!C.hollow||T.frame.kind!=='tower'||typeof vnBody!=='function'||typeof KratorInteriors==='undefined')return xtDraw(T),null;
 C.hollow.length=0;const X={T,o,C,bods:{},ops:[]};XT_HOLLOW.cur=X;
 try{xtDraw(T);}finally{XT_HOLLOW.cur=null;}
 if(!X.Q){C.hollow.length=0;return null;}
 const it=XT_HOLLOW.item(T,X.Q,o);vnHollowFlush(C);VHOLLOW.plans[it.key]=xtLocalPlan(it,C);vnIxStructure(C,it);
 /* every planned door against the openings drawn: the face it is on, and an opening there that spans it */
 const K=(globalThis.KDOORCUT=globalThis.KDOORCUT||{}),k=o.cutKey||'xtemple',Kc=K[k]=K[k]||{planned:0,cut:0,uncut:0,first:[]};
 const want=[{B:X.bods.shaft0,face:0,x:it.bodies[0].doors[0].at[0],w:2.2,id:'shaft.door'}];
 for(const r of it.rooms)for(const d of r.doors){const B=r.id==='nave'?X.bods.nave:X.bods.porch,back=/back$/.test(d.id);want.push({B,face:back?1:0,x:d.at[0],w:d.w,id:d.id});}
 for(const q of want){Kc.planned++;const u=q.B?(q.face===0?q.x-q.B.x:-(q.x-q.B.x)):0;
  if(q.B&&q.B.ops.some(op=>op.door&&op.face===q.face&&Math.abs(op.u-u)<=Math.max(.3,op.w/2-q.w/2+.05)))Kc.cut++;
  else{Kc.uncut++;if(Kc.first.length<12)Kc.first.push({key:it.key,door:q.id,at:[q.x],why:'no opening drawn on its face'});}}
 C.hollow.length=0;return it;}
/* the hollow masses, in place of 88xb's xtMass while XT_HOLLOW.cur is set */
{const _xtMass=xtMass;
 xtMass=function(T,A,col){const X=XT_HOLLOW.cur;if(!X||X.T!==T)return _xtMass(T,A,col);
  if(!X.Q){X.Q=xtLayout(T,col);X.G=XT_HOLLOW.geom(T,X.Q,X.o);}
  const o=X.o,P=T.frame.plinth,t=o.t==null?.8:o.t,tn=o.tn==null?.6:o.tn,item=o.item||XT_HOLLOW.ITEM[col.pre]||'xWashB',floor=o.floor||'vStone',floorC=o.floorC||col.stone;
  if(A.id==='sanctum'){const ST=XT_HOLLOW.shaftStoreys(A),n=ST.length;xtReg(XT_ROOM.sanctum,A.cx,A.cz,Math.max(A.w,A.d)/2,A.top);
   ST.forEach((s,i)=>{const hall=i===n-1,c=hall?col.hall:col.wall;
    const B=vnBody(hall?'xWashB':item,A.cx,s.y,A.cz,s.w,s.h,s.d,0,c,{t,k:1-s.k,floor:i===0?floor:false,floorC});X.bods['shaft'+i]=B;
    if(i>0)xtFloorRing(A.cx,A.cz,s.y-SLAB_XT,SLAB_XT,s.w-2*t+.06,s.d-2*t+.06,XT_HOLLOW.shaftPoly(ST,i).map(p=>[p[0]+A.cx,p[1]+A.cz]),t,'vWood',col.tim);
    if(i<n-1)xtRing(XT_MATTE,A.cx,s.y+s.h-.08,A.cz,.1,s.wt+.06,s.dt+.06,s.wt-.5,s.dt-.5,xC(XPAL.black));
    /* arrow slits, two to a storey on the west face and on the back (the east face and the front keep the record's niches) */
    if(i>0)for(const u of[-2.6,2.6]){const y=s.y+1.0,g=1-(1-s.k)*1.0/s.h;
     vnWin(A.cx-s.w/2*g,y,A.cz+u,-Math.PI/2,.45,1.1,'glass',XT_MATTE,col.trim);vnWin(A.cx+u,y,A.cz-s.d/2*g,Math.PI,.45,1.1,'glass',XT_MATTE,col.trim);}});
   /* the door onto the nave, at the foot of the shaft's front */
   vnDoor(A.cx,P,A.cz+ST[0].d/2+.02,0,2.2,3.2,XT_MATTE,col.trim,col.dark,false);return;}
  if(A.id==='nave'){const g=X.G.nave;xtReg(XT_ROOM.nave,A.cx,g.cz,Math.max(g.w,g.d)/2,A.top);
   const B=vnBody(item,A.cx,g.y,g.cz,g.w,g.h,g.d,0,col.wall,{t:tn,k:g.k,floor,floorC});X.bods.nave=B;
   /* its back wall out where the shaft's front wall stands behind it (a door-sized hole as the record counts it: the whole span) */
   const sw=X.G.shaftHalf*2-.1;B.ops.push({face:1,u:0,w:sw,y0:0,y1:g.h,door:true});
   /* the corners the solid nave ran back into the shaft's batter, beside the shaft: solid, their outer face leaning as the nave's */
   const ext=g.z0-(A.cz-A.d/2);if(ext>.05)for(const s of[-1,1]){const xi=A.cx+s*X.G.shaftHalf,xo=A.cx+s*g.w/2,lean=g.k*g.w/2,zc=g.z0-ext/2;
    const xa=Math.min(xi,xo-s*lean),xb=Math.max(xi,xo-s*lean);vB(item,(xa+xb)/2,g.y,zc,Math.abs(xb-xa),g.h,ext+.04,0,col.wall);
    const tilt=Math.atan(lean/g.h),xm=xo-s*(lean/2+.3);kput(item,[xm,g.y+g.h/2,zc],vQ(0,0,s>0?tilt:-tilt),[.6,g.h/Math.cos(tilt),ext+.04],col.wall);}
   /* the door onto the gate hall, and the columns */
   if(X.G.porch)vnDoor(A.cx,P,g.z1+.02,0,2.6,3.4,XT_MATTE,col.trim,col.dark,false);
   for(const c of X.G.cols)xnCol(c[0],P+.02,c[1],g.h-.07,.22,0,col.hall,col.trim);
   return;}
  if(A.id==='porch'){const g=X.G.porch;xtReg(XT_ROOM.porch,A.cx,g.cz,Math.max(g.w,g.d)/2,A.top);
   const B=vnBody(item,A.cx,g.y,g.cz,g.w,g.h,g.d,0,col.wall,{t:tn,k:g.k,floor,floorC});X.bods.porch=B;
   B.ops.push({face:1,u:0,w:g.w,y0:0,y1:g.h,door:true});return;}
  return _xtMass(T,A,col);};}
const SLAB_XT=.25;
/* a band under a roof (xnBand, 72-xa-helpers) drawn hollow: a ring in the wall's head, not a slab across the room under it */
{const _xnBand=xnBand;
 xnBand=function(x,y,z,w,d,ry,h,c,o){if(!XT_HOLLOW.cur||ry)return _xnBand.apply(this,arguments);o=o||{};h=h||.7;c=c||xC(xPick(XPAL.maroon));
  xtRing('xBandB',x,y,z,h,w+.18,d+.18,w-.7,d-.7,c);for(const dy of[-.06,h-.02])xtRing('xPaint',x,y+dy,z,.08,w+.3,d+.3,w-.7,d-.7,xC(XPAL.white));
  if(o.gold){const n=Math.max(1,Math.round(w/2.6));for(let i=0;i<n;i++){const p=loc(x,z,-w/2+w*(i+.5)/n,d/2+.12,0);kput('xDiscG',[p[0],y+h/2,p[1]],qEuler(0,0,0).multiply(qEuler(Math.PI/2,0,0)),[h*.32,.06,h*.32],xC(xPick(XPAL.gold)));}}};}
