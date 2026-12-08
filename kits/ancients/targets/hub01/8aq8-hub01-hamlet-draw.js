/* ==================== Hub 01: the robot hamlets, drawn ====================
   hbHamlets(C) lays the nodes out (HB_HAMLETS.make, 8aq7-hub01-hamlet-plan.js), registers every record in core/tags,
   then draws it: the marshalling yard, the lanes, the feeder road to the nearest of the hub's roads, each building
   from the mine set at its record's box, and the robots (tracked ore haulers, four-legged crawlers) in their docks,
   at the works and on the lanes. C is the builder's own kit (8aq-hub01.js passes its merge lists, its ground H, the
   roads it laid and the ground it keeps). A builder draws a record; it does not decide where it goes.
   Every draw here comes from core/rand, one stream per record and state (KRAND.hash of the record's id), never from
   the kit's rng(): the hamlets move nothing else on the page, and the intact and present sites share one layout.
   Ruined (d = 1), the nodes still run, as the hub does: rusted, drifted, some docks and sheds fallen in, but the
   relay masts stand, the eyes burn cold cyan, and the haulers still carry ore.
   Burnt out (C.bd: Hub 02 and the Ancient Mines, targets/hub02), nothing runs: most buildings fell in, the masts and
   the overseers' domes among them, every eye is dark, and the robots are charred husks where they stopped, drawn
   once into the kit's merged sets (no live slots). C.dk keys the streams (a page with two burnt sites gives each its
   own), C.pre and C.tag name its records and its core/tags set, C.NM its labels. */
const HB_LIVE={};   /* dk (d) -> the present site's live robots (liveMeshes): 91y-hub01-sim-page.js drives them */
function hbHamlets(C){
 if(typeof KHAMLET==='undefined'||typeof HB_HAMLETS==='undefined'||typeof KRAND==='undefined')return [];
 const {d,dd,ST,gx,gz,Y0,Q,FLAT,NG,BOX,BEAM,LG,put,mark,H,RAYS,KEEP}=C;
 const bd=!!C.bd,dk=C.dk!=null?C.dk:d,TK=C.tag||'hub01',NMP=C.NM&&C.NM!=='Hub 01'?C.NM+', ':'';
 // ---- where a node may build: the valley floor's flat ring outside the collar, off every arm, road and kept work
 const ok=(x,z)=>{const r=Math.hypot(x,z);if(r<640||r>1660||Math.abs(H(x,z))>.3)return false;
  for(const k of KEEP)if(Math.hypot(x-k[0],z-k[1])<k[2])return false;
  for(const R of RAYS){const a=x*Math.cos(R.th)+z*Math.sin(R.th),p=Math.abs(-x*Math.sin(R.th)+z*Math.cos(R.th));
   if(a>R.r0-20&&a<R.r1+20&&p<R.w/2+14)return false;}
  return true;};
 const NODES=HB_HAMLETS.make(ok);

 // ---- core/tags, before anything is drawn
 const T=typeof KTAGS!=='undefined'?(KTAGS[TK]||(KTAGS[TK]=KTAGS.create({build:'ancients-'+TK}))):null;
 const W=(x,z,y)=>[x+gx,Y0+(y||0),z+gz],pre=(C.pre||'')+(bd?'burnt/':dd?'now/':'built/'),STT=bd?'burnt':dd?'ruined':'intact';
 const TYPES={works:['industry'],warehouse:['industry'],general:['industry'],civic:['civic'],religious:['religious'],
  food:['infrastructure'],house:['infrastructure']};
 const SEED=KRAND.child(12300,'hub01-hamlets');
 const SR=(id,salt)=>KRAND.stream(KRAND.hash(SEED,KHAMLET.idHash(id),salt|0,dk));

 // ---- colours
 const hsl=(h,s,l)=>new THREE.Color().setHSL(h,s,l);
 const STEEL=st=>bd?hsl(st.range(.03,.07),st.range(.1,.25),st.range(.025,.055)):dd?hsl(st.range(.02,.08),st.range(.15,.28),st.range(.22,.32)):hsl(st.range(.55,.6),st.range(.05,.12),st.range(.34,.46));
 const HULL=st=>bd?hsl(st.range(.05,.09),st.range(.05,.12),st.range(.015,.035)):dd?hsl(st.range(.07,.1),st.range(.06,.14),st.range(.56,.68)):hsl(.1,.04,st.range(.8,.88));
 const PALE=st=>hsl(st.range(.08,.12),st.range(.04,.1),bd?st.range(.05,.09):dd?st.range(.36,.46):st.range(.7,.8));
 const DUST=st=>bd?hsl(st.range(.06,.1),st.range(.03,.08),st.range(.07,.13)):hsl(st.range(.07,.1),st.range(.12,.22),st.range(.6,.7));
 const DARK=new THREE.Color(0x1d1f22),ORE=hsl(.06,.12,.2),EARTH=st=>hsl(.07,.14,st.range(.28,.36));
 const DEPC={'rare-earth':hsl(.04,.32,.4),copper:hsl(.43,.38,.36),tin:hsl(.08,.14,.2),iron:hsl(.03,.5,.3),
  gold:hsl(.13,.55,.5),silver:hsl(.6,.04,.6),coal:hsl(0,0,.1),sulfur:hsl(.15,.7,.55),saltpeter:hsl(.1,.05,.82)};
 const EYE=bd?null:dd?'hbEyeC':'hbEyeW',SLIT=bd?null:dd?'hbAI':'hbLamp',RINGC=bd?new THREE.Color(0x2a2622):dd?new THREE.Color(0x8ff0ff):new THREE.Color(0xffd49a);

 // ---- a record's frame: a across its front, b toward its front, y up; L(a,y,b) is a site point
 const frame=(x,z,ry,pf)=>{const c=Math.cos(ry),s=Math.sin(ry),L=(a,y,b)=>[x+a*c+b*s,y,z-a*s+b*c],q=qEuler(0,ry,0),PUT=pf||put;
  return {L,q,ry,F:[s,0,c],Rt:[c,0,-s],
   B:(k,top,a,y0,b,sx,sy,sz,bot)=>{const p=L(a,0,b);BOX(k,top,p[0],y0,p[2],sx,sy,sz,-ry,bot);},
   P:(n,a,y,b,sc,col,qq)=>{if(n)PUT(n,L(a,y,b),qq||q,sc,col);},   /* n null: a dark eye or slit (burnt) */
   S:(a0,y0,b0,a1,y1,b1,t,col)=>{const p0=L(a0,y0,b0),p1=L(a1,y1,b1),dx=p1[0]-p0[0],dy=p1[1]-p0[1],dz=p1[2]-p0[2];
    PUT('hbBox',[(p0[0]+p1[0])/2,(p0[1]+p1[1])/2,(p0[2]+p1[2])/2],qFacing([dx,dy,dz]),[t,t,Math.hypot(dx,dy,dz)],col);},
   V:(a0,a1,y0,y1,b)=>Q('VOID',[L(a0,y0,b),L(a1,y0,b),L(a1,y1,b),L(a0,y1,b)],[[0,0],[1,0],[1,1],[0,1]])};};
 const heap=(f,st,a,b,r,n,sz)=>{for(let i=0;i<n;i++){const t=st.next()*TAU,q=Math.pow(st.next(),1.8);
  f.P('rubble',a+Math.cos(t)*r*q,(1-q)*sz*.4+sz*.3,b+Math.sin(t)*r*q,[sz*st.range(.7,1.5),sz*st.range(.5,1),sz*st.range(.7,1.5)],
   hsl(st.range(.05,.1),st.range(.04,.12),bd?st.range(.04,.09):st.range(.18,.3)),qEuler(st.next()*3,st.next()*3,st.next()*3));}};
 const drift=(f,st,a,b,l,w,h)=>{if(dd)f.P('hbDrift',a,-.3,b,[l,h,w],DUST(st));};

 // ---- the robots
 // Every robot is LIVE: its parts are kept in its own frame (a slot: {node, kind, x, z, yaw, lane, pose, parts}) and drawn
 // into instanced sets of their own after the nodes (liveMeshes, below), so the machines' economy (91y) can show as many as
 // it counts and drive the haulers, and the worker robots (91x: core/charactermodels's mod_robot_hub, baked still) can stand
 // in for the box crawlers. A crawler's boxes are its stand-in until the figures are baked; a worker slot has none.
 let nbots=0,curNode=null;const LIVE=[];
 const bot=(kind,x,z,yaw,st,par,lane)=>{const parts=[],f=bd?frame(x,z,yaw,(n,p,q,s,c)=>put(n,[p[0],p[1]-.2,p[2]],q,s,c)):frame(0,0,0,(n,p,q,s,c)=>parts.push({n,p,q,s,c}));
  if(!bd)LIVE.push({node:curNode,kind,x,z,yaw,lane:lane||null,pose:kind==='crawler'?'idle':null,parts});
  const hc=HULL(st);
  if(kind==='hauler'){for(const a of [-1.3,1.3])f.P('hbBox',a,.7,0,[1,1.4,6],DARK);
   f.P('hbBox',0,1.9,-.2,[2.4,1.2,5.2],hc);f.P('hbBox',0,3.1,-1,[2.8,1.3,3.4],hc.clone().offsetHSL(0,0,-.12));
   f.P('hbBox',0,3,2,[1.7,1.1,1.3],hc);
   if(st.chance(bd?0:dd?.5:.7))f.P('hbDrift',0,3.7,-1,[1.2,.6,1.5],ORE);
   for(const a of [-.45,.45])f.P(EYE,a,3.1,2.68,[.16,.16,.08]);}
  else{f.P('hbBox',0,1.05,0,[1.1,.6,1.5],hc);f.P('hbBox',0,1.35,.85,[.6,.42,.45],hc);
   for(const a of [-1,1])for(const b of [-1,1])f.S(a*.5,1,b*.45,a*1.1,0,b*1.2,.14,DARK);
   f.P(EYE,0,1.4,1.09,[.18,.1,.05]);}
  if(T&&par)T.child(par,{'class':'life',kind:kind==='hauler'?'robot-hauler':'robot-worker',key:'hub01:'+(kind==='hauler'?kind:'worker'),at:W(x,z),ry:yaw,
   tags:{culture:'ancient',state:bd?'burnt':'intact'}});
  nbots++;};
 // a worker robot at its work: no stand-in, only the figure (91x), posed for the work (dig at the face, hammer at the plant)
 const DEAD=[];
 const worker=(x,z,yaw,pose,par)=>{
  if(bd){DEAD.push({x,z,yaw});if(typeof HB_KCHAR!=='undefined')return;   /* the robot itself is drawn lying dead (targets/hub02/91x) */
   const st=SR(curNode+':dead:'+DEAD.length,7),c=HULL(st),q=qEuler(Math.PI/2*st.range(.8,1),yaw+st.range(-.6,.6),st.range(-.3,.3));
   put('hbPod',[x,.42,z],q,[.42,.5,1.05],c);put('hbPod',[x+st.range(-1,1),.2,z+st.range(-1,1)],qEuler(st.next()*3,st.next()*3,0),[.26,.2,.3],c);
   for(let k=0;k<2;k++)put('hbBox',[x+st.range(-1.4,1.4),.08,z+st.range(-1.4,1.4)],qEuler(0,st.next()*TAU,Math.PI/2),[.13,1.5,.13],DARK);}
  else LIVE.push({node:curNode,kind:'worker',x,z,yaw,lane:null,pose,parts:[]});
  if(T&&par)T.child(par,{'class':'life',kind:'robot-worker',key:'hub01:worker',at:W(x,z),ry:yaw,tags:{culture:'ancient',state:bd?'burnt':'intact'}});
  nbots++;};
 const WORKPOSE={'hb-headframe':'dig','hb-adit':'dig','hb-drill':'dig','hb-crusher':'hammer','hb-loadout':'hammer','hb-fab':'hammer'};

 // ---- THE MINE SET: one drawer per key, in the record's frame (front +b); wk is a fallen-in building (ruin only)
 const PIECE={
  'hb-headframe':(f,st,wk)=>{const sc=STEEL(st),bc=-6,top=wk?26:40,hr=y=>6-3.8*y/40;
   f.B('CONC','CONC',0,-.2,bc,14,.6,14);
   for(const a of [-1,1])for(const b of [-1,1])BEAM('METAL',f.L(a*6,0,bc+b*6),f.L(a*hr(top),top,bc+b*hr(top)),1.3,1.3);
   for(let y=12;y<top;y+=12){const r=hr(y),cs=[[-r,-r],[r,-r],[r,r],[-r,r]];
    for(let i=0;i<4;i++)BEAM('METAL',f.L(cs[i][0],y,bc+cs[i][1]),f.L(cs[(i+1)%4][0],y,bc+cs[(i+1)%4][1]),.6,.6);}
   BEAM('METAL',f.L(0,top-2,bc+1.5),f.L(0,0,8),1.6,1.6);
   f.B('METAL','DECK',0,top-1.6,bc,6,1.6,6,'SHADE');
   if(!wk){for(const a of [-1.2,1.2]){f.P('hbRing',a,top+2.4,bc,3,sc,qFacing(f.Rt));f.S(a,top+2.2,bc+2.6,a,7,10,.12,DARK);}
    if(!dd)f.P('hbLamp',0,top+.4,bc,[1,.4,1]);}
   else heap(f,st,6,bc+8,8,10,1.6);
   f.B('METAL','ROOF',0,0,10,14,9,9,'SHADE');mark(f.L(0,6.4,14.53),f.F,3.4);},
  'hb-adit':(f,st,wk)=>{const ec=EARTH(st);
   f.P('hbDrift',0,0,-5,[10,10,9],ec);f.P('hbDrift',7,0,7,[3,2.2,4],ec);
   f.B('CONC','CONC',0,-.3,2,11,9,4);f.V(-3,3,0,6,4.02);mark(f.L(0,7.6,4.04),f.F,2.2);
   for(const a of [-.7,.7])f.P('hbBox',a,.12,9,[.14,.18,10],DARK);
   for(let b=4.6;b<14;b+=1.2)f.P('hbBox',0,.05,b,[2.2,.1,.3],hsl(.07,.2,.25));
   for(const b of [7.5,10.4])if(st.chance(wk?.3:.8)){f.P('hbBox',0,.9,b,[1.8,1.2,2.4],STEEL(st));f.P('hbDrift',0,1.5,b,[.8,.4,1.1],ORE);}
   if(wk)heap(f,st,0,5,4,8,1.2);},
  'hb-crusher':(f,st,wk)=>{const sc=STEEL(st),hb=-7,inc=b=>1.2+(13-b)*17.8/14;
   for(const a of [-1,1])for(const b of [-1,1])f.P('hbBox',a*5,6,hb+b*5,[1,12,1],sc);
   f.B('METAL','ROOF',0,12,hb,12,10,12,'SHADE');
   {const p=f.L(0,0,hb);NG('METAL',p[0],p[2],4,-f.ry+Math.PI/4,6,12,1.6,6);}
   BEAM('METAL',f.L(0,1.2,13),f.L(0,19,-1),2.4,1.4);
   for(const b of [9,5,1])f.P('hbBox',0,inc(b)/2,b,[.8,inc(b),.8],sc);
   f.B('CONC','SHADE',0,-.2,13,6,.6,4);f.P('hbDrift',0,0,hb,[4.5,3.2,4.5],ORE);
   mark(f.L(-3.6,17,-.97),f.F,3);if(wk)heap(f,st,4,hb,6,8,1.4);},
  'hb-loadout':(f,st,wk)=>{const sc=STEEL(st);
   for(const a of [-.75,.75])f.P('hbBox',a,.12,0,[.14,.18,24],DARK);
   for(let b=-11.4;b<12;b+=1.2)f.P('hbBox',0,.05,b,[2.4,.1,.3],hsl(.07,.2,.25));
   for(const a of [-5,5])for(const b of [-9,9])f.P('hbBox',a,5.5,b,[.9,11,.9],sc);
   f.B('METAL','DECK',0,11,0,12,1.2,22,'SHADE');
   for(const b of [-5,5]){const p=f.L(0,0,b);NG('TANK',p[0],p[2],16,0,12.2,26,5,5);NG('METAL',p[0],p[2],16,0,8,11,1,4.2);
    LG('ROOF',lathe({rFn:y=>5*(1-y/2)+.01,H:2,nu:16,nv:2}),p[0],26,p[2]);}
   if(!wk){f.P('hbBox',0,1.6,-3,[2.6,2,7],sc.clone().offsetHSL(0,0,.1));f.P('hbDrift',0,2.6,-3,[1.1,.5,3],ORE);}
   else heap(f,st,0,0,5,8,1.4);},
  'hb-drill':(f,st,wk)=>{const hc=dd?hsl(.08,.3,.42):hsl(.12,.5,.55);
   f.B('CONC','CONC',0,-.2,0,10,.4,16);
   for(const a of [-2.4,2.4])f.P('hbBox',a,1,-1,[1.4,1.8,8],DARK);
   f.P('hbBox',0,2.8,-1.5,[4.6,1.8,6.5],hc);f.P('hbBox',-1,4.7,-3.6,[2.4,2,2.2],hc.clone().offsetHSL(0,0,-.1));
   if(wk)f.P('hbBox',0,.8,7.5,[.9,.9,12],STEEL(st));
   else{f.P('hbBox',0,13,2.2,[.9,22,.9],STEEL(st));f.P('hbBox',0,24.4,2.2,[1.6,.8,1.6],STEEL(st));
    if(!dd)f.P('hbLamp',0,25,2.2,[.8,.3,.8]);}
   f.P('hbCyl',0,.3,4,[.4,.6,.4],DARK);f.P('hbDrift',0,0,4,[1.8,.35,1.8],DUST(st));},
  'hb-orebin':(f,st,wk)=>{const sc=STEEL(st);
   for(const a of [-1,1])for(const b of [-1,1])f.P('hbBox',-2.5+a*4.5,4.5,b*4.5,[.9,9,.9],sc);
   f.B('METAL','ROOF',-2.5,9,0,10,7,10,'SHADE');
   {const p=f.L(-2.5,0,0);NG('METAL',p[0],p[2],4,-f.ry+Math.PI/4,5,9,1.2,7);}
   {const p=f.L(5.2,0,0);LG('ROCK',lathe({rFn:y=>3.4*(1-y/3.6)+.01,H:3.6,nu:16,nv:2}),p[0],0,p[2]);}
   mark(f.L(-2.5,13,5.03),f.F,2.4);if(wk)heap(f,st,-2.5,2,5,8,1.3);},
  'hb-power':(f,st,wk)=>{const sc=STEEL(st),tc=dd?hsl(.1,.12,.3):hsl(.3,.08,.36),pc=PALE(st);
   f.B('CONC','CONC',0,-.2,0,18,.5,14);
   for(let i=0;i<3;i++){const a=-5.5+i*5.5;f.P('hbBox',a,1.9,-3,[3,3.4,2.4],tc);
    for(const s of [-1,1])f.P('hbBox',a+s*1.75,1.6,-3,[.4,2.6,2],tc.clone().offsetHSL(0,0,-.08));
    f.P('hbCyl',a,4.2,-3,[.25,1.2,.25],hsl(.6,.05,.75));}
   if(!wk){for(const a of [-7.5,7.5])f.P('hbBox',a,4.5,2,[.6,9,.6],sc);f.P('hbBox',0,8.8,2,[15.6,.6,.6],sc);}
   else heap(f,st,0,2,5,6,1.1);
   for(const a of [-3.6,3.6]){f.P('hbBox',a,1.3,4.6,[5.2,2.6,2.4],pc);f.P(SLIT,a,1.9,5.82,[3,.14,.05]);}},
  'hb-relay':(f,st,wk)=>{const sc=STEEL(st),HT=wk?30:46,lg=k=>{const t=k/3*TAU+.5;return [Math.cos(t),Math.sin(t)];},rr=y=>4-3.3*y/46;
   f.B('CONC','CONC',0,-.2,0,9,.5,9);
   for(let k=0;k<3;k++){const l=lg(k);BEAM('METAL',f.L(l[0]*4,0,l[1]*4),f.L(l[0]*rr(HT),HT,l[1]*rr(HT)),.7,.7);}
   for(let y=0;y+6<=HT;y+=6)for(let k=0;k<3;k++){const a=lg(k),b=lg((k+1)%3);
    BEAM('METAL',f.L(a[0]*rr(y),y,a[1]*rr(y)),f.L(b[0]*rr(y+6),y+6,b[1]*rr(y+6)),.25,.25);}
   if(!wk){for(const s of [-1,1]){const dir=f.L(s,0,.6),o=f.L(0,0,0),dv=[dir[0]-o[0],0,dir[2]-o[2]];
     f.P('hbBall',s*1.4,30+(s+1)*4,.8,[1.9,1.9,.5],PALE(st),qFacing(dv));}
    f.P('hbCyl',0,HT+4,0,[.15,8,.15],sc);}
   else{const l=lg(1);BEAM('METAL',f.L(l[0]*2,.6,l[1]*2),f.L(l[0]*16,.6,l[1]*16),.7,.7);}
   f.P(EYE,0,HT+1.3,0,1.3);},
  'hb-control':(f,st,wk)=>{
   f.B('CLAD','ROOF',0,0,0,14,7,10,'SHADE');f.B('CONC','CONC',0,7,0,15,.6,11);
   f.P(SLIT,0,5,5.03,[10,.3,.06]);f.V(1,4,0,3.2,5.02);mark(f.L(-4.5,2.6,5.04),f.F,2.4);
   f.P('hbCyl',4,10.6,-2,[.18,6,.18],STEEL(st));f.P('hbBall',-3.5,8.4,-2,[1.4,1.4,1.4],PALE(st));
   if(wk)heap(f,st,4,6,5,6,1.2);},
  'hb-fab':(f,st,wk)=>{const n=3,wd=20/n;
   f.B('METAL',null,0,0,0,20,7,14);
   for(let k=0;k<n;k++){const a0=-10+k*wd,a1=a0+wd;if(wk&&k===1){heap(f,st,a0+wd/2,0,4,8,1.4);continue;}
    Q('ROOF',[f.L(a0,7,-7),f.L(a0,7,7),f.L(a1,10,7),f.L(a1,10,-7)],[[0,0],[14/12,0],[14/12,.6],[0,.6]]);
    Q('SHADE',[f.L(a1,7,-7),f.L(a1,7,7),f.L(a1,10,7),f.L(a1,10,-7)],[[0,0],[14/12,0],[14/12,.25],[0,.25]]);
    for(const b of [-7,7])Q('METAL',[f.L(a0,7,b),f.L(a1,7,b),f.L(a1,10,b),f.L(a1,10,b)],[[0,0],[.8,0],[.8,.4],[.8,.4]]);}
   for(const a of [-5,5])f.V(a-2.6,a+2.6,0,5,7.02);mark(f.L(0,5.8,7.03),f.F,1.8);},
  'hb-rack':(f,st,wk,par)=>{const sc=STEEL(st);
   f.B('CONC','CONC',0,-.2,0,9,.4,6);f.B('METAL',null,0,0,-2.7,9,4.4,.5);
   if(!wk){f.B('METAL','ROOF',0,4.4,-.2,9.4,.35,6.2,'SHADE');for(const a of [-4.4,4.4])f.P('hbBox',a,2.2,2.6,[.3,4.4,.3],sc);}
   else heap(f,st,0,1,3,5,.9);
   for(let i=0;i<4;i++){const a=-3.4+i*2.27;f.P(SLIT,a,3,-2.42,[.5,.12,.05]);
    if(st.chance(dd?.75:.85)){const p=f.L(a,0,-.6);bot('crawler',p[0],p[2],f.ry,st,par);}}},
  'hb-garage':(f,st,wk,par)=>{
   if(!wk)f.B('CLAD','ROOF',0,0,0,13,7,10,'SHADE');else{f.B('CLAD',null,0,0,0,13,4.8,10);heap(f,st,0,0,4,8,1.2);}
   for(const a of [-3.2,3.2])f.V(a-2.4,a+2.4,0,4.6,5.02);mark(f.L(0,wk?4.5:6,5.03),f.F,1.3);
   for(const a of [-3.2,3.2])if(st.chance(.55)){const p=f.L(a,0,7.2);bot('hauler',p[0],p[2],f.ry+(st.chance(.5)?Math.PI:0),st,par);}},
  'hb-bay':(f,st,wk,par)=>{
   f.B('METAL',wk?null:'ROOF',0,0,0,20,9,14,'SHADE');f.V(-6,6,0,7,7.02);mark(f.L(-8,7.4,7.03),f.F,1.6);
   if(wk)heap(f,st,3,0,6,10,1.6);
   {const p=f.L(0,0,5.5);bot('hauler',p[0],p[2],f.ry,st,par);}
   for(const a of [-8.4,8.4])if(st.chance(.7)){const p=f.L(a,0,8.4);bot('crawler',p[0],p[2],f.ry+st.range(-.6,.6),st,par);}},
  'hb-overseer':(f,st,wk)=>{const p=f.L(0,0,0),rot=Math.PI/2-f.ry-Math.PI/8,ap=7.4*Math.cos(Math.PI/8);
   NG('CLAD',p[0],p[2],8,rot,0,7,7.4,7.4);
   LG('DOME',lathe({rFn:y=>7.4*Math.sqrt(Math.max(0,1-Math.pow(y/5,2)))+.01,H:5,nu:24,nv:6,hole:wk?holeFn(.8,12161,null,1.4):null}),p[0],7,p[2]);
   f.P('hbRing',0,7.2,0,7.5,RINGC,qEuler(Math.PI/2,0,0));f.P(EYE,0,12.6,0,1.1);
   f.V(-1.6,1.6,0,3.4,ap+.03);mark(f.L(0,5,ap+.04),f.F,1.8);}};

 // ---- the nodes
 const out=[];
 for(const N of NODES){const S=N.spec,v=N.v;curNode=S.id;
  if(v.error){console.warn('Hub 01: '+S.id+' not placed: '+v.error);continue;}
  const recs=v.records.filter(Boolean),stN=SR(S.id,1);
  const HID=T?T.add({id:pre+S.id,'class':'infrastructure',kind:'hamlet',key:'hub01:node',name:S.name,at:W(v.site.x,v.site.z),r:360,h:50,
   tags:{culture:'ancient',types:['industry'],state:STT}}).id:null;
  // the marshalling yard (the green) and the lanes
  {const g=v.green,f=frame(g.x,g.z,g.ry);FLAT('CONC',[f.L(-g.w/2,.3,-g.d/2),f.L(g.w/2,.3,-g.d/2),f.L(g.w/2,.3,g.d/2),f.L(-g.w/2,.3,g.d/2)]);}
  const lane=(p0,p1,w,id)=>{const dx=p1[0]-p0[0],dz=p1[1]-p0[1],L=Math.hypot(dx,dz);if(L<1)return;const nx=-dz/L*w/2,nz=dx/L*w/2;
   FLAT('ROAD',[[p0[0]+nx,.55,p0[1]+nz],[p1[0]+nx,.55,p1[1]+nz],[p1[0]-nx,.55,p1[1]-nz],[p0[0]-nx,.55,p0[1]-nz]]);
   if(T)T.child(HID,{'class':'infrastructure',kind:'lane',key:'hub01:lane',at:W((p0[0]+p1[0])/2,(p0[1]+p1[1])/2),ry:Math.atan2(dx,dz),size:[w,L,0],
    tags:{culture:'ancient'}});
   const st=SR(id,2),yaw=Math.atan2(dx,dz);
   for(let t=18;t<L-6;t+=st.range(30,60)){const x=p0[0]+dx*t/L,z=p0[1]+dz*t/L;
    if(st.chance(.55)){const s=st.chance(.5)?1:-1;bot('hauler',x+nx/w*2*s*1.6,z+nz/w*2*s*1.6,yaw+(s>0?0:Math.PI),st,HID,
     {p0,p1,side:s*1.6,t:t/L,dir:s});}
    if(!dd&&st.chance(.6)){const lx=x+nx/w*2*(w/2+1.2),lz=z+nz/w*2*(w/2+1.2);put('hbCyl',[lx,4.5,lz],null,[.2,9,.2],DARK);put('hbLamp',[lx,9.3,lz],null,[1,.35,1]);}}};
  v.lanes.forEach(l=>lane(l.pts[0],l.pts[1],l.w,l.id));
  // the feeder road: from the main lane's end (or the yard) to the nearest of the hub's roads
  {const main=v.lanes.find(l=>/:lane:0$/.test(l.id)),s0=main?main.pts[1]:[v.site.x,v.site.z];
   let best=null;const cand=(p,w)=>{const dd2=Math.hypot(p[0]-s0[0],p[1]-s0[1]);if(!best||dd2<best.d)best={p,w,d:dd2};};
   for(const R of RAYS)if(R.road){const a=clamp(s0[0]*Math.cos(R.th)+s0[1]*Math.sin(R.th),R.r0,R.r1);cand([a*Math.cos(R.th),a*Math.sin(R.th)],R.w);}
   {const r=Math.hypot(s0[0],s0[1]);cand([s0[0]*516/r,s0[1]*516/r],8);}
   if(best&&best.d>best.w){const k=(best.d-best.w/2-1)/best.d;lane(s0,[s0[0]+(best.p[0]-s0[0])*k,s0[1]+(best.p[1]-s0[1])*k],8,S.id+':feeder');}}
  // the buildings
  let n=0;const RECS=[];
  for(const r of recs){const st=SR(r.id,3),f=frame(r.x,r.z,r.ry),dr=PIECE[r.key];
   const wk=bd?st.chance(r.head?.5:r.role==='religious'?.3:.65):dd&&!r.head&&st.chance(r.role==='house'?.3:r.role==='works'?.12:r.role==='religious'?0:.15);   /* the AI's own (relay, overseer) never fall */
   const BID=T?T.child(HID,{'class':'building',kind:r.role==='works'?'mine-works':r.role==='house'?'robot-dock':r.role,key:'hub01:'+r.key,
    name:HB_MINESET[r.key].what.split(/[:,]/)[0],at:W(r.x,r.z),ry:r.ry,size:[r.w,r.d,r.h],
    tags:{culture:'ancient',types:TYPES[r.role]||['industry'],state:bd?'burnt':wk?'ruined':'intact'}}).id:null;
   RECS.push({id:r.id,key:r.key,role:r.role,x:r.x,z:r.z,ry:r.ry,wk:!!wk});
   if(dr)dr(f,st,wk,BID);
   if(r.role==='works'&&r.key!=='hb-drill'&&st.chance(.7)){const p=f.L(r.w/2+4,0,st.range(-r.d/3,r.d/3));bot('hauler',p[0],p[2],f.ry+st.range(-.4,.4),st,BID);}
   // the workers at a works that stands, in a row across its front, facing it (a stream of their own: nothing above moves)
   if(WORKPOSE[r.key]&&(!wk||bd)){const sw=SR(r.id,6),k=r.key==='hb-drill'?2:3+Math.floor(sw.next()*2);
    for(let i=0;i<k;i++){const a=(i-(k-1)/2)*2.4+sw.range(-.4,.4),p=f.L(a,0,r.d/2+sw.range(2.2,3.4));
     worker(p[0],p[2],f.ry+Math.PI+sw.range(-.35,.35),WORKPOSE[r.key],BID);}}
   if(dd){drift(f,st,r.w/2+1,0,st.range(4,8),r.d*.6,st.range(1,2.5));if(st.chance(.5))drift(f,st,-r.w/2-1,st.range(-2,2),st.range(3,6),r.d*.4,st.range(1,2));}
   REGISTER({name:NMP+S.name+': '+HB_MINESET[r.key].what.split(/[:,]/)[0]+' ('+ST+')',x:r.x,z:r.z,y:Y0,r:Math.hypot(r.w,r.d)/2,h:r.h});n++;}
  // the ore deposits (kits/resources nodes, placed by the plan): an outcrop each, the kind's colour, the grade's size
  for(const D of N.deposits||[]){const st=SR(D.id,5),g=typeof RES_ORE!=='undefined'&&RES_ORE.grades[D.grade]||{size:5,rank:1},sz=g.size;
   const col=DEPC[D.kind]||DEPC.iron,f=frame(D.x,D.z,st.next()*TAU);
   if(T)T.child(HID,{'class':'feature',kind:'resource-node',key:'res:node-'+D.kind+'-'+D.grade,name:D.kind+' deposit ('+D.grade+')',
    at:W(D.x,D.z),r:sz,h:sz*.5,tags:{culture:'generic',harvest:{works:'mine',item:typeof RES_ORE!=='undefined'&&RES_ORE.kinds[D.kind]?RES_ORE.kinds[D.kind].item:D.kind}}});
   f.P('hbDrift',0,-.2,0,[sz*1.5,sz*.32,sz*1.2],col.clone().offsetHSL(0,-.04,-.06));
   for(let i=0,k=6+g.rank*5;i<k;i++){const t=st.next()*TAU,q=Math.sqrt(st.next())*sz*.8,s=sz*st.range(.12,.26);
    f.P('rubble',Math.cos(t)*q,s*.4+sz*.1*(1-q/sz),Math.sin(t)*q,[s*st.range(.8,1.4),s*st.range(.6,1),s*st.range(.8,1.4)],
     col.clone().offsetHSL(0,0,st.range(-.06,.08)),qEuler(st.next()*3,st.next()*3,st.next()*3));}
   REGISTER({name:NMP+S.name+': the '+D.kind+' deposit ('+D.grade+' grade)',x:D.x,z:D.z,y:Y0,r:sz,h:sz*.6});}
  out.push({id:S.id,name:S.name,x:v.site.x,z:v.site.z,pop:v.census.pop,buildings:n,recs:RECS,deposits:(N.deposits||[]).map(D=>Object.assign({},D)),
   works:recs.filter(r=>r.role==='works').map(r=>({key:r.key,x:r.x,z:r.z,ry:r.ry}))});}
 out.bots=nbots;out.dead=DEAD;
 if(LIVE.length&&C.G)HB_LIVE[dk]=liveMeshes(C.G,H);
 return out;

 // ---- the live robots: one instanced set per part kind, its own (LOD leaves it alone: lodSkip), in the site group's
 // frame. pose(slot, x, z, yaw, on) places a robot (off: its parts at scale 0); flush() uploads; ver counts the poses.
 // figures(on): the worker robots are drawn (91x), so a crawler's boxes stand down (s.fig) and the slot only says where
 // the figure stands. On the present site eight spare haulers (spare: true) wait hidden for the haul routes (91y).
 function liveMeshes(G,H){const sp=SR('hub01-routes',4);curNode=null;
  if(dd)for(let i=0;i<8;i++){bot('hauler',0,0,0,sp,null,null);LIVE[LIVE.length-1].spare=true;nbots--;}
  const cnt={},M={},fill={};for(const s of LIVE)for(const p of s.parts)cnt[p.n]=(cnt[p.n]||0)+1;
  const grp=new THREE.Group();grp.name='hub01-live-robots';G.add(grp);
  for(const n in cnt){const def=KIT.defs[n],mat=def.mat.clone();if(def.mat.onBeforeCompile)mat.onBeforeCompile=def.mat.onBeforeCompile;
   const im=new THREE.InstancedMesh(def.geo,mat,cnt[n]);im.instanceMatrix.setUsage(THREE.DynamicDrawUsage);im.frustumCulled=false;
   im.userData.lodSkip=true;im.userData.inspectLabel='a robot of the mine nodes';grp.add(im);M[n]=im;fill[n]=0;}
  const pv=new THREE.Vector3(),sv=new THREE.Vector3(),q0=new THREE.Quaternion(),WH=new THREE.Color(0xffffff);
  for(const s of LIVE){s.idx=[];for(const p of s.parts){const i=fill[p.n]++;s.idx.push(i);pv.set(p.p[0],p.p[1],p.p[2]);
   if(typeof p.s==='number')sv.set(p.s,p.s,p.s);else sv.set(p.s[0],p.s[1],p.s[2]);
   p.m=new THREE.Matrix4().compose(pv,p.q||q0,sv);M[p.n].setColorAt(i,p.c||WH);}}
  const RM=new THREE.Matrix4(),TM=new THREE.Matrix4(),Z=new THREE.Matrix4().makeScale(0,0,0),YQ=new THREE.Quaternion(),UP=new THREE.Vector3(0,1,0),ONE=new THREE.Vector3(1,1,1);
  const L={slots:LIVE,group:grp,H,ver:0,fig:false};
  const pose=(s,x,z,yaw,on)=>{const box=on&&!(L.fig&&s.pose);
   if(box){YQ.setFromAxisAngle(UP,yaw);pv.set(x,Math.max(0,H(x,z)),z);RM.compose(pv,YQ,ONE);}
   for(let k=0;k<s.parts.length;k++){const p=s.parts[k];M[p.n].setMatrixAt(s.idx[k],box?TM.multiplyMatrices(RM,p.m):Z);}
   s.on=!!on;s.at=[x,z,yaw];L.ver++;};
  const flush=()=>{for(const n in M){M[n].instanceMatrix.needsUpdate=true;if(M[n].instanceColor)M[n].instanceColor.needsUpdate=true;}};
  const figures=on=>{L.fig=!!on;for(const s of LIVE)if(s.pose)pose(s,s.at[0],s.at[1],s.at[2],s.on);flush();};
  for(const s of LIVE)pose(s,s.x,s.z,s.yaw,!s.spare);flush();
  return Object.assign(L,{pose,flush,figures});}}
